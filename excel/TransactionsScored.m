let
    ProjectRoot = "C:\path\to\project",
    Source = Csv.Document(
        File.Contents(ProjectRoot & "\data\processed\transactions_scored.csv"),
        [Delimiter = ",", Encoding = 65001, QuoteStyle = QuoteStyle.Csv]
    ),
    PromotedHeaders = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),
    TypedColumns = Table.TransformColumnTypes(
        PromotedHeaders,
        {
            {"txn_id", Int64.Type},
            {"time_seconds", Int64.Type},
            {"day_index", Int64.Type},
            {"hour_index", Int64.Type},
            {"hour_of_day", Int64.Type},
            {"amount", type number},
            {"risk_segment", type text},
            {"is_fraud", Int64.Type},
            {"fraud_probability", type number},
            {"risk_score", type number}
        },
        "en-US"
    )
in
    TypedColumns
