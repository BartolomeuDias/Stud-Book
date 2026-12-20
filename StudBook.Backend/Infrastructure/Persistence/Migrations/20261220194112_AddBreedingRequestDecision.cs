using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace StudBook.Infrastructure.Persistence.Migrations
{
    /// <inheritdoc />
    public partial class AddBreedingRequestDecision : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<DateTime>(
                name: "DecidedAt",
                table: "BreedingRequests",
                type: "timestamp with time zone",
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "DenialReason",
                table: "BreedingRequests",
                type: "character varying(2000)",
                maxLength: 2000,
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "RuleCode",
                table: "BreedingRequests",
                type: "character varying(64)",
                maxLength: 64,
                nullable: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "DecidedAt",
                table: "BreedingRequests");

            migrationBuilder.DropColumn(
                name: "DenialReason",
                table: "BreedingRequests");

            migrationBuilder.DropColumn(
                name: "RuleCode",
                table: "BreedingRequests");
        }
    }
}
