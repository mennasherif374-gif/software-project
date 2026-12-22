using System.Text.Json.Serialization;

namespace Daleel.Api.Dtos;

public class ApiErrorDto
{
    public string Error { get; set; } = "";
    public string Message { get; set; } = "";

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public BookSummaryDto? Book { get; set; }

    public ApiErrorDto(string error, string message)
    {
        Error = error;
        Message = message;
    }
}
