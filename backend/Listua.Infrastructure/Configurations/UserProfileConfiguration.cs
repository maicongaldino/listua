using Listua.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Listua.Infrastructure.Configurations;

public sealed class UserProfileConfiguration : IEntityTypeConfiguration<UserProfile>
{
    public void Configure(EntityTypeBuilder<UserProfile> builder)
    {
        builder.ToTable("user_profiles");
        builder.HasKey(x => x.Id);
        builder.Property(x => x.Id).ValueGeneratedNever();
        builder.Property(x => x.AuthUserId).IsRequired().HasMaxLength(128);
        builder.HasIndex(x => x.AuthUserId).IsUnique();
        builder.Property(x => x.DisplayName).IsRequired().HasMaxLength(40);
        builder.Property(x => x.Email).HasMaxLength(200);
        builder.Property(x => x.AuthProvider).IsRequired().HasMaxLength(32);
        builder.Property(x => x.AvatarUrl).HasMaxLength(500);
        builder.Property(x => x.AcceptedTermsVersion).IsRequired().HasMaxLength(20);
        builder.Property(x => x.ThemePreference).IsRequired().HasMaxLength(16);
    }
}
