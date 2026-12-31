using Listua.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Listua.Infrastructure.Configurations;

public sealed class ShoppingItemConfiguration : IEntityTypeConfiguration<ShoppingItem>
{
    public void Configure(EntityTypeBuilder<ShoppingItem> builder)
    {
        builder.ToTable("shopping_items");
        builder.HasKey(x => x.Id);
        builder.Property(x => x.Id).ValueGeneratedNever();
        builder.Property(x => x.Name).IsRequired().HasMaxLength(120);
        builder.Property(x => x.Unit).IsRequired().HasMaxLength(20);
        builder.Property(x => x.Notes).HasMaxLength(300);
        builder.Property(x => x.PhotoUrl).HasMaxLength(500);
        builder.Property(x => x.Barcode).HasMaxLength(64);
        builder.Property(x => x.AddedBy).HasMaxLength(80);
        builder.Property(x => x.AddedByAuthUserId).HasMaxLength(128);
    }
}
