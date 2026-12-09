using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using StudBook.Domain;

namespace Infrastructure.Configurations;

public class HorseRecordConfiguration : IEntityTypeConfiguration<HorseRecord>
{
    public void Configure(EntityTypeBuilder<HorseRecord> b)
    {
        b.HasKey(x => x.Id);

        b.Property(x => x.Type).HasConversion<string>().HasMaxLength(32);
        b.Property(x => x.Summary).IsRequired().HasMaxLength(200);
        b.Property(x => x.Notes).HasMaxLength(2000);

        b.HasOne(x => x.Horse)
            .WithMany(h => h.Records)
            .HasForeignKey(x => x.HorseId)
            .OnDelete(DeleteBehavior.Restrict);

        b.HasIndex(x => new { x.HorseId, x.RecordedOn });
        b.HasIndex(x => new { x.HorseId, x.Type });
    }
}