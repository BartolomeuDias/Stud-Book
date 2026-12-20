using Application.Abstractions;
using Application.DTOs;
using StudBook.Domain;

namespace Application.Services.CompatibilityRules;

public class PairCheckService(
    ICompatibilityRuleRepository rules,
    IHorseRepository horses,
    IHorseRecordRepository records,
    IMatingRepository matings) : IPairCheckService
{
    public const string CloseKin = "NO_CLOSE_KIN";
    public const string MareReady = "MARE_READY";
    public const string StallionAvailable = "STALLION_AVAILABLE";

    public async Task<PairCheckDto> CheckAsync(
        int stallionId,
        int mareId,
        DateOnly plannedOn,
        CancellationToken cancellationToken = default)
    {
        if (stallionId == mareId)
            throw new ArgumentException("Жеребец и кобыла не могут быть одной записью.");

        var stallion = await horses.GetByIdAsync(stallionId, cancellationToken)
            ?? throw new KeyNotFoundException($"Лошадь id={stallionId} не найдена.");
        var mare = await horses.GetByIdAsync(mareId, cancellationToken)
            ?? throw new KeyNotFoundException($"Лошадь id={mareId} не найдена.");

        if (stallion.Sex != HorseSex.Stallion
            || stallion.Category is not (HorseCategory.OwnStallion or HorseCategory.ManagedStallion))
        {
            throw new ArgumentException(
                "Проверка пары доступна для жеребца ранчо (OwnStallion или ManagedStallion).");
        }

        if (mare.Sex != HorseSex.Mare)
            throw new ArgumentException("Вторая лошадь должна быть кобылой (Mare).");

        var active = (await rules.ListAsync(cancellationToken))
            .Where(r => r.IsActive)
            .OrderBy(r => r.Priority)
            .ThenBy(r => r.Code);

        var violations = new List<PairCheckViolationDto>();
        foreach (var rule in active)
        {
            if (!await FailsAsync(rule, stallion, mare, plannedOn, cancellationToken))
                continue;

            var detail = rule.Code == CloseKin
                ? DescribeCloseKin(stallion, mare, rule.Threshold ?? 2)
                : null;
            violations.Add(new PairCheckViolationDto(
                rule.Code,
                rule.DenialMessage,
                string.IsNullOrWhiteSpace(detail) ? null : detail));
        }

        if (violations.Count == 0)
            return Result(stallion, mare, plannedOn, allowed: true, null, null, null, violations);

        var first = violations[0];
        var kinshipDetail = violations
            .FirstOrDefault(v => v.RuleCode == CloseKin)
            ?.KinshipDetail;

        return Result(
            stallion,
            mare,
            plannedOn,
            allowed: false,
            first.RuleCode,
            first.Reason,
            kinshipDetail,
            violations);
    }

    private async Task<bool> FailsAsync(
        CompatibilityRule rule,
        Horse stallion,
        Horse mare,
        DateOnly plannedOn,
        CancellationToken cancellationToken)
    {
        switch (rule.Code)
        {
            case CloseKin:
                return IsCloseKin(stallion, mare, rule.Threshold ?? 2);
            case MareReady:
                return !await IsMareReadyAsync(mare.Id, plannedOn, cancellationToken);
            case StallionAvailable:
                return await ExceedsSeasonLimitAsync(
                    stallion.Id, plannedOn, rule.Threshold, cancellationToken);
            default:
                return false;
        }
    }

    /// <summary>
    /// Родитель либо общий отец или общая мать.
    /// При пороге 2 и выше — ещё дед или бабка. Глубже порога не запрещаем.
    /// </summary>
    internal static bool IsCloseKin(Horse a, Horse b, int generations)
    {
        if (IsParent(a, b) || IsParent(b, a))
            return true;
        if (generations >= 2 && (IsGrandparent(a, b) || IsGrandparent(b, a)))
            return true;
        if (a.SireId is int sire && sire == b.SireId)
            return true;
        if (a.DamId is int dam && dam == b.DamId)
            return true;
        return false;
    }

    /// <summary>
    /// Конкретная связь для экрана проверки. Общий текст правила остаётся в reason.
    /// </summary>
    internal static string? DescribeCloseKin(Horse stallion, Horse mare, int generations)
    {
        if (mare.SireId == stallion.Id)
            return $"{stallion.Name} is the sire of {mare.Name}.";
        if (mare.DamId == stallion.Id)
            return $"{stallion.Name} is the dam of {mare.Name}.";
        if (stallion.SireId == mare.Id)
            return $"{mare.Name} is the sire of {stallion.Name}.";
        if (stallion.DamId == mare.Id)
            return $"{mare.Name} is the dam of {stallion.Name}.";

        if (generations >= 2)
        {
            var grand = DescribeGrandparent(stallion, mare) ?? DescribeGrandparent(mare, stallion);
            if (grand is not null)
                return grand;
        }

        var sameSire = stallion.SireId is int sire && sire == mare.SireId;
        var sameDam = stallion.DamId is int dam && dam == mare.DamId;
        if (sameSire && sameDam)
        {
            return $"Full siblings: same sire ({ParentName(stallion.Sire, stallion.SireId)}) and same dam ({ParentName(stallion.Dam, stallion.DamId)}).";
        }

        if (sameSire)
            return $"Half siblings through the sire {ParentName(stallion.Sire, stallion.SireId)}.";
        if (sameDam)
            return $"Half siblings through the dam {ParentName(stallion.Dam, stallion.DamId)}.";

        return null;
    }

    private static string? DescribeGrandparent(Horse ancestor, Horse descendant)
    {
        if (descendant.Sire?.SireId == ancestor.Id)
            return $"{ancestor.Name} is the paternal grandsire of {descendant.Name}.";
        if (descendant.Sire?.DamId == ancestor.Id)
            return $"{ancestor.Name} is the paternal granddam of {descendant.Name}.";
        if (descendant.Dam?.SireId == ancestor.Id)
            return $"{ancestor.Name} is the maternal grandsire of {descendant.Name}.";
        if (descendant.Dam?.DamId == ancestor.Id)
            return $"{ancestor.Name} is the maternal granddam of {descendant.Name}.";
        return null;
    }

    private static string ParentName(Horse? parent, int? parentId) =>
        parent?.Name ?? $"id {parentId}";

    private static bool IsParent(Horse child, Horse parent) =>
        child.SireId == parent.Id || child.DamId == parent.Id;

    private static bool IsGrandparent(Horse ancestor, Horse descendant)
    {
        var sire = descendant.Sire;
        var dam = descendant.Dam;
        return (sire is not null && IsParent(sire, ancestor))
            || (dam is not null && IsParent(dam, ancestor));
    }

    private async Task<bool> IsMareReadyAsync(
        int mareId,
        DateOnly plannedOn,
        CancellationToken cancellationToken)
    {
        var history = await records.ListByHorseAsync(
            mareId, HorseRecordType.Readiness, cancellationToken);

        var latest = history
            .Where(r => r.RecordedOn <= plannedOn)
            .OrderByDescending(r => r.RecordedOn)
            .ThenByDescending(r => r.Id)
            .FirstOrDefault();

        if (latest is null)
            return false;
        if (!latest.Summary.Trim().Equals("Ready", StringComparison.OrdinalIgnoreCase))
            return false;
        return latest.ValidUntil is null || latest.ValidUntil >= plannedOn;
    }

    /// <summary>
    /// Календаря занятости нет. Правило блокирует только лимит случек за год даты.
    /// Пустой порог никого не запрещает.
    /// </summary>
    private async Task<bool> ExceedsSeasonLimitAsync(
        int stallionId,
        DateOnly plannedOn,
        int? threshold,
        CancellationToken cancellationToken)
    {
        if (threshold is null or < 1)
            return false;

        var season = await matings.ListByStallionSeasonAsync(
            stallionId, plannedOn.Year, cancellationToken);
        return season.Count >= threshold.Value;
    }

    private static PairCheckDto Result(
        Horse stallion,
        Horse mare,
        DateOnly plannedOn,
        bool allowed,
        string? ruleCode,
        string? reason,
        string? kinshipDetail,
        IReadOnlyList<PairCheckViolationDto> violations) =>
        new(
            stallion.Id,
            stallion.Name,
            mare.Id,
            mare.Name,
            plannedOn.ToString("yyyy-MM-dd"),
            allowed,
            ruleCode,
            string.IsNullOrWhiteSpace(reason) ? null : reason,
            string.IsNullOrWhiteSpace(kinshipDetail) ? null : kinshipDetail,
            violations);
}
