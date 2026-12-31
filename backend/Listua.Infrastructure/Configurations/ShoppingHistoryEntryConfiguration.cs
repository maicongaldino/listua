using Listua.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Listua.Infrastructure.Configurations;

public sealed class ShoppingHistoryEntryConfiguration : IEntityTypeConfiguration<ShoppingHistoryEntry>
{
    public void Configure(EntityTypeBuilder<ShoppingHistoryEntry> builder)
    {
        builder.ToTable("shopping_history");
        builder.HasKey(x => x.Id);
        builder.Property(x => x.Id).ValueGeneratedNever();
        builder.Property(x => x.OwnerAuthUserId).HasMaxLength(128);
        builder.Property(x => x.Title).IsRequired().HasMaxLength(100);
        builder.Property(x => x.Category).IsRequired().HasMaxLength(40);
        builder.Property(x => x.TotalSpent).HasPrecision(12, 2);
        builder.Property(x => x.ItemsJson).IsRequired();
        builder.HasIndex(x => new { x.OwnerAuthUserId, x.CompletedAtUtc });
    }
}
