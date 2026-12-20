using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using StudBook.Domain;

namespace Infrastructure.Configurations;

public class BreedingRequestConfiguration : IEntityTypeConfiguration<BreedingRequest>
{
    public void Configure(EntityTypeBuilder<BreedingRequest> b)
    {
        b.HasKey(x => x.Id);

        b.Property(x => x.Status).HasConversion<string>().HasMaxLength(32);
        b.Property(x => x.RuleCode).HasMaxLength(64);
        b.Property(x => x.DenialReason).HasMaxLength(2000);

        b.HasOne(x => x.Client)
            .WithMany()
            .HasForeignKey(x => x.ClientId)
            .OnDelete(DeleteBehavior.Restrict);

        b.HasOne(x => x.Mare)
            .WithMany()
            .HasForeignKey(x => x.MareId)
            .OnDelete(DeleteBehavior.Restrict);

        b.HasOne(x => x.Stallion)
            .WithMany()
            .HasForeignKey(x => x.StallionId)
            .OnDelete(DeleteBehavior.Restrict);

        b.HasIndex(x => x.ClientId);
        b.HasIndex(x => x.Status);

        b.ToTable(t =>
        {
            t.HasCheckConstraint(
                "CK_BreedingRequests_DistinctHorses",
                "\"StallionId\" <> \"MareId\"");
            t.HasCheckConstraint(
                "CK_BreedingRequests_Period",
                "\"PeriodEnd\" >= \"PeriodStart\"");
        });
    }
}
