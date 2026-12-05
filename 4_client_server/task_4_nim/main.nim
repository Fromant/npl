import std/[asyncdispatch, asyncnet, strutils, unicode]

when isMainModule:
  import std/os

const maxTextBytes = 65536

proc reverseText*(text: string): string =
  unicode.reversed(text)

proc serve(client: AsyncSocket) {.async.} =
  try:
    while true:
      let line = await client.recvLine(maxLength = maxTextBytes + 2)
      if line.len == 0:
        break
      if line[0] != ':' or line.len > maxTextBytes + 1:
        break
      await client.send(":" & reverseText(line[1 .. ^1]) & "\r\n")
  except CatchableError as error:
    stderr.writeLine(error.msg)
  finally:
    client.close()

proc runServer(port: Port) {.async.} =
  let listener = newAsyncSocket()
  defer: listener.close()
  listener.setSockOpt(OptReuseAddr, true)
  listener.bindAddr(port, "0.0.0.0")
  listener.listen()
  echo "Listening on port ", port.int
  var connectionNumber = 0
  while true:
    let client = await listener.accept()
    inc connectionNumber
    echo "Connection #", connectionNumber
    asyncCheck serve(client)

proc runClient(host: string, port: Port) =
  let client = newAsyncSocket()
  defer: client.close()
  waitFor client.connect(host, port)
  echo "Enter text. End input to exit."
  for line in stdin.lines:
    if line.len > maxTextBytes:
      stderr.writeLine("Text exceeds ", maxTextBytes, " bytes")
      continue
    waitFor client.send(":" & line & "\r\n")
    let reply = waitFor client.recvLine(maxLength = maxTextBytes + 2)
    if reply.len == 0 or reply[0] != ':':
      raise newException(IOError, "Invalid response from server")
    echo reply[1 .. ^1]

proc parsePort(value: string): Port =
  let number = parseInt(value)
  if number < 1 or number > 65535:
    raise newException(ValueError, "Port must be between 1 and 65535")
  Port(number)

when isMainModule:
  let args = commandLineParams()
  try:
    if args.len == 2 and args[0] == "server":
      waitFor runServer(parsePort(args[1]))
    elif args.len == 3 and args[0] == "client":
      runClient(args[1], parsePort(args[2]))
    else:
      quit("Usage: main server PORT | main client HOST PORT", QuitFailure)
  except CatchableError as error:
    quit("Error: " & error.msg, QuitFailure)
