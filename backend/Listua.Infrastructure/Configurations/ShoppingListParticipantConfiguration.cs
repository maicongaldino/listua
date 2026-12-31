using Listua.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Listua.Infrastructure.Configurations;

public sealed class ShoppingListParticipantConfiguration : IEntityTypeConfiguration<ShoppingListParticipant>
{
    public void Configure(EntityTypeBuilder<ShoppingListParticipant> builder)
    {
        builder.ToTable("shopping_list_participants");
        builder.HasKey(x => x.Id);
        builder.Property(x => x.Id).ValueGeneratedNever();
        builder.Property(x => x.AuthUserId).HasMaxLength(128);
        builder.Property(x => x.DisplayName).IsRequired().HasMaxLength(80);
        builder.Property(x => x.Role).IsRequired().HasMaxLength(20);
        builder.HasIndex(x => new { x.ShoppingListId, x.AuthUserId });
    }
}
