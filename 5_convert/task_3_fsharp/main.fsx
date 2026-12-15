open System

let symbols =
    [ 1000,"M"; 900,"CM"; 500,"D"; 400,"CD"; 100,"C"; 90,"XC"
      50,"L"; 40,"XL"; 10,"X"; 9,"IX"; 5,"V"; 4,"IV"; 1,"I" ]

let toRoman number =
    if number < 1 || number > 3999 then invalidArg "number" "Ожидается число от 1 до 3999"
    let mutable rest = number
    let result = Text.StringBuilder()
    for value, symbol in symbols do
        while rest >= value do
            result.Append(symbol) |> ignore
            rest <- rest - value
    result.ToString()

let fromRoman (input: string) =
    let text = input.ToUpperInvariant()
    let mutable rest = text
    let mutable total = 0
    for value, symbol in symbols do
        while rest.StartsWith(symbol, StringComparison.Ordinal) do
            total <- total + value
            rest <- rest.Substring(symbol.Length)
    if rest <> "" || total < 1 || total > 3999 || toRoman total <> text then
        invalidArg "input" "Некорректная римская запись"
    total

if fsi.CommandLineArgs.Length = 2 then
    let input = fsi.CommandLineArgs.[1].Trim()
    try
        match Int32.TryParse input with
        | true, n -> printfn "%s" (toRoman n)
        | _ -> printfn "%d" (fromRoman input)
    with :? ArgumentException as e ->
        eprintfn "%s" e.Message
        Environment.ExitCode <- 1
elif System.IO.Path.GetFileName(fsi.CommandLineArgs.[0]) = "main.fsx" then
    printfn "dotnet fsi main.fsx 42 | dotnet fsi main.fsx XLII"
