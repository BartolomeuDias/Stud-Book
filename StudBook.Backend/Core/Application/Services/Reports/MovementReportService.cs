using Application.Abstractions;
using Application.DTOs;
using StudBook.Domain;

namespace Application.Services.Reports;

public class MovementReportService(
    IPlacementRepository placements,
    IMatingRepository matings) : IMovementReportService
{
    public const string SharedLocation = "SharedLocation";
    public const string Mating = "Mating";

    public async Task<MovementContactReportDto> GetAsync(
        DateOnly from,
        DateOnly to,
        CancellationToken cancellationToken = default)
    {
        if (from > to)
            throw new ArgumentException("Дата начала периода не может быть позже даты конца.");

        var overlapping = await placements.ListOverlappingAsync(from, to, cancellationToken);
        var horseIds = overlapping.Select(p => p.HorseId).Distinct().ToArray();
        var history = await placements.ListByHorseIdsAsync(horseIds, cancellationToken);
        var periodMatings = await matings.ListInPeriodAsync(from, to, cancellationToken);

        var contacts = BuildSharedContacts(overlapping, from, to);
        contacts.AddRange(BuildMatingContacts(periodMatings));

        contacts.Sort(static (a, b) =>
        {
            var byDate = string.CompareOrdinal(a.From, b.From);
            if (byDate != 0)
                return byDate;
            var byKind = string.CompareOrdinal(a.Kind, b.Kind);
            return byKind != 0 ? byKind : string.CompareOrdinal(a.HorseName, b.HorseName);
        });

        var horses = BuildPresence(history, from, to, contacts);

        return new MovementContactReportDto(
            from.ToString("yyyy-MM-dd"),
            to.ToString("yyyy-MM-dd"),
            horses,
            contacts);
    }

    private static List<RanchPresenceDto> BuildPresence(
        IReadOnlyList<HorsePlacement> history,
        DateOnly from,
        DateOnly to,
        IReadOnlyList<HorseContactDto> contacts)
    {
        var rows = new List<RanchPresenceDto>();

        foreach (var group in history.GroupBy(p => p.HorseId))
        {
            var ordered = group.OrderBy(p => p.ArrivedOn).ThenBy(p => p.Id).ToList();
            foreach (var visit in SplitVisits(ordered))
            {
                if (!visit.Exists(p => Overlaps(p, from, to)))
                    continue;

                var horse = visit[0].Horse;
                var rawOrigin = visit[0].Origin;
                var origin = string.IsNullOrWhiteSpace(rawOrigin) ? null : rawOrigin.Trim();
                var leftOn = visit[^1].LeftOn;
                var contactCount = contacts.Count(c =>
                    c.HorseId == group.Key || c.OtherHorseId == group.Key);

                rows.Add(new RanchPresenceDto(
                    group.Key,
                    horse?.Name ?? "",
                    horse?.Category.ToString() ?? "",
                    origin,
                    visit[0].ArrivedOn.ToString("yyyy-MM-dd"),
                    leftOn?.ToString("yyyy-MM-dd"),
                    leftOn is null,
                    contactCount));
            }
        }

        rows.Sort(static (a, b) =>
        {
            var byArrival = string.CompareOrdinal(a.ArrivedOn, b.ArrivedOn);
            return byArrival != 0 ? byArrival : string.CompareOrdinal(a.HorseName, b.HorseName);
        });

        return rows;
    }

    /// <summary>
    /// Новый заезд начинается с непустого Origin или если между отъездом и следующим прибытием больше одного дня.
    /// Пустой Origin — переезд внутри ранчо, источник заезда не меняется.
    /// </summary>
    private static List<List<HorsePlacement>> SplitVisits(IReadOnlyList<HorsePlacement> ordered)
    {
        var visits = new List<List<HorsePlacement>>();
        List<HorsePlacement>? current = null;
        HorsePlacement? previous = null;

        foreach (var placement in ordered)
        {
            if (current is null || previous is null || !IsContinuation(previous, placement))
            {
                current = [];
                visits.Add(current);
            }

            current.Add(placement);
            previous = placement;
        }

        return visits;
    }

    private static bool IsContinuation(HorsePlacement previous, HorsePlacement next)
    {
        if (!string.IsNullOrWhiteSpace(next.Origin))
            return false;

        if (previous.LeftOn is null)
            return true;

        return next.ArrivedOn <= previous.LeftOn.Value.AddDays(1);
    }

    private static List<HorseContactDto> BuildSharedContacts(
        IReadOnlyList<HorsePlacement> overlapping,
        DateOnly periodFrom,
        DateOnly periodTo)
    {
        var contacts = new List<HorseContactDto>();

        for (var i = 0; i < overlapping.Count; i++)
        {
            for (var j = i + 1; j < overlapping.Count; j++)
            {
                var left = overlapping[i];
                var right = overlapping[j];
                if (left.HorseId == right.HorseId || left.LocationId != right.LocationId)
                    continue;

                if (!TryClipOverlap(left, right, periodFrom, periodTo, out var overlapFrom, out var overlapTo))
                    continue;

                var first = left.HorseId < right.HorseId ? left : right;
                var second = first == left ? right : left;

                contacts.Add(new HorseContactDto(
                    SharedLocation,
                    first.HorseId,
                    first.Horse?.Name ?? "",
                    second.HorseId,
                    second.Horse?.Name ?? "",
                    first.Location?.Name ?? second.Location?.Name,
                    overlapFrom.ToString("yyyy-MM-dd"),
                    overlapTo.ToString("yyyy-MM-dd")));
            }
        }

        return contacts;
    }

    private static List<HorseContactDto> BuildMatingContacts(IReadOnlyList<Mating> periodMatings)
    {
        var contacts = new List<HorseContactDto>(periodMatings.Count);
        foreach (var mating in periodMatings)
        {
            var day = mating.ServedOn.ToString("yyyy-MM-dd");
            contacts.Add(new HorseContactDto(
                Mating,
                mating.StallionId,
                mating.Stallion?.Name ?? "",
                mating.MareId,
                mating.Mare?.Name ?? "",
                null,
                day,
                day));
        }

        return contacts;
    }

    private static bool Overlaps(HorsePlacement placement, DateOnly from, DateOnly to) =>
        placement.ArrivedOn <= to && (placement.LeftOn is null || placement.LeftOn >= from);

    private static bool TryClipOverlap(
        HorsePlacement left,
        HorsePlacement right,
        DateOnly periodFrom,
        DateOnly periodTo,
        out DateOnly overlapFrom,
        out DateOnly overlapTo)
    {
        var start = left.ArrivedOn > right.ArrivedOn ? left.ArrivedOn : right.ArrivedOn;
        var end = Earlier(EndOf(left), EndOf(right));

        if (start > end)
        {
            overlapFrom = default;
            overlapTo = default;
            return false;
        }

        overlapFrom = start < periodFrom ? periodFrom : start;
        overlapTo = end > periodTo ? periodTo : end;
        return overlapFrom <= overlapTo;
    }

    private static DateOnly EndOf(HorsePlacement placement) =>
        placement.LeftOn ?? DateOnly.MaxValue;

    private static DateOnly Earlier(DateOnly left, DateOnly right) =>
        left < right ? left : right;
}
