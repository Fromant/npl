#load "main.fsx"
open Main

for n in [1..100] @ [110..10..1000] @ [1100..100..3900] @ [3999] do
    if fromRoman (toRoman n) <> n then failwithf "Ошибка для %d" n

for n, roman in [4,"IV"; 49,"XLIX"; 944,"CMXLIV"; 1994,"MCMXCIV"] do
    if toRoman n <> roman || fromRoman roman <> n then failwith roman

let expectError f =
    try
        f () |> ignore
        failwith "Ожидалась ошибка"
    with :? System.ArgumentException -> ()

for s in [""; "IIII"; "IL"; "VX"; "MMMM"; "ABC"] do
    expectError (fun () -> fromRoman s)
for n in [0; 4000] do
    expectError (fun () -> toRoman n)
printfn "OK"
