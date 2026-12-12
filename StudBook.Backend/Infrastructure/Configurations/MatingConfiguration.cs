using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using StudBook.Domain;

namespace Infrastructure.Configurations;

public class MatingConfiguration : IEntityTypeConfiguration<Mating>
{
    public void Configure(EntityTypeBuilder<Mating> b)
    {
        b.HasKey(x => x.Id);

        b.Property(x => x.Notes).HasMaxLength(2000);

        b.HasOne(x => x.Stallion)
            .WithMany()
            .HasForeignKey(x => x.StallionId)
            .OnDelete(DeleteBehavior.Restrict);

        b.HasOne(x => x.Mare)
            .WithMany()
            .HasForeignKey(x => x.MareId)
            .OnDelete(DeleteBehavior.Restrict);

        b.HasIndex(x => new { x.StallionId, x.ServedOn });

        b.ToTable(t => t.HasCheckConstraint(
            "CK_Matings_DistinctHorses",
            "\"StallionId\" <> \"MareId\""));
    }
}
