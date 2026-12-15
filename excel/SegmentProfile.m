let
    ProjectRoot = "C:\path\to\project",
    Source = Csv.Document(
        File.Contents(ProjectRoot & "\data\processed\segment_profile.csv"),
        [Delimiter = ",", Encoding = 65001, QuoteStyle = QuoteStyle.Csv]
    ),
    PromotedHeaders = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),
    TypedColumns = Table.TransformColumnTypes(
        PromotedHeaders,
        {
            {"risk_segment", type text},
            {"txn_count", Int64.Type},
            {"fraud_count", Int64.Type},
            {"total_amount", type number},
            {"avg_amount", type number},
            {"fraud_loss", type number},
            {"avg_fraud_probability", type number},
            {"fraud_rate", type number},
            {"risk_lift", type number},
            {"risk_tier", type text}
        },
        "en-US"
    )
in
    TypedColumns
