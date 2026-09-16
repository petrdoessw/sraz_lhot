using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace SrazLhot.Web.Data.Migrations
{
    /// <inheritdoc />
    public partial class RemoveProgramItemEndsAt : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "EndsAt",
                table: "ProgramItems");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<DateTime>(
                name: "EndsAt",
                table: "ProgramItems",
                type: "timestamp without time zone",
                nullable: true);
        }
    }
}
