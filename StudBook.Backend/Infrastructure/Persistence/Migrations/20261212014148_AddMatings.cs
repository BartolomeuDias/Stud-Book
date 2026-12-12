using System;
using Microsoft.EntityFrameworkCore.Migrations;
using Npgsql.EntityFrameworkCore.PostgreSQL.Metadata;

#nullable disable

namespace StudBook.Infrastructure.Persistence.Migrations
{
    /// <inheritdoc />
    public partial class AddMatings : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateTable(
                name: "Matings",
                columns: table => new
                {
                    Id = table.Column<int>(type: "integer", nullable: false)
                        .Annotation("Npgsql:ValueGenerationStrategy", NpgsqlValueGenerationStrategy.IdentityByDefaultColumn),
                    StallionId = table.Column<int>(type: "integer", nullable: false),
                    MareId = table.Column<int>(type: "integer", nullable: false),
                    ServedOn = table.Column<DateOnly>(type: "date", nullable: false),
                    Notes = table.Column<string>(type: "character varying(2000)", maxLength: 2000, nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Matings", x => x.Id);
                    table.CheckConstraint("CK_Matings_DistinctHorses", "\"StallionId\" <> \"MareId\"");
                    table.ForeignKey(
                        name: "FK_Matings_Horses_MareId",
                        column: x => x.MareId,
                        principalTable: "Horses",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_Matings_Horses_StallionId",
                        column: x => x.StallionId,
                        principalTable: "Horses",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateIndex(
                name: "IX_Matings_MareId",
                table: "Matings",
                column: "MareId");

            migrationBuilder.CreateIndex(
                name: "IX_Matings_StallionId_ServedOn",
                table: "Matings",
                columns: new[] { "StallionId", "ServedOn" });
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "Matings");
        }
    }
}
