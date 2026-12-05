import java.nio.file.Files
import java.nio.file.Path
import java.nio.file.StandardCopyOption

class ChecksumTransfer {
    static long copyAndSum(InputStream input, OutputStream output, long length) {
        if (length < 0) {
            throw new IOException('Invalid file length')
        }
        byte[] buffer = new byte[8192]
        long sum = 0
        while (length > 0) {
            int count = input.read(buffer, 0, (int) Math.min(length, buffer.length))
            if (count == -1) {
                throw new EOFException('Incomplete file')
            }
            for (int i = 0; i < count; i++) {
                sum += buffer[i] & 0xff
            }
            output.write(buffer, 0, count)
            length -= count
        }
        sum
    }

    static boolean validName(String name) {
        name ==~ /[^.\x00-\x1f\/\\:<>|"\?*][^\x00-\x1f\/\\:<>|"\?*]*/ &&
            !name.endsWith('.') && !name.endsWith(' ') &&
            !(name ==~ /(?i)(CON|PRN|AUX|NUL|COM[0-9]|LPT[0-9])([ .].*)?/)
    }

    static void receive(Socket socket, Path directory) {
        socket.withCloseable {
            socket.soTimeout = 15000
            def input = new DataInputStream(new BufferedInputStream(socket.inputStream))
            def reply = new DataOutputStream(new BufferedOutputStream(socket.outputStream))
            Path temporary = null
            try {
                String name = input.readUTF()
                if (!validName(name)) {
                    throw new IOException('Invalid file name')
                }
                long length = input.readLong()
                temporary = Files.createTempFile(directory, '.upload-', '.tmp')
                long sum = Files.newOutputStream(temporary).withCloseable { output ->
                    copyAndSum(input, output, length)
                }
                Files.move(temporary, directory.resolve(name), StandardCopyOption.REPLACE_EXISTING)
                reply.writeBoolean(true)
                reply.writeLong(sum)
            } catch (IOException error) {
                reply.writeBoolean(false)
                reply.writeUTF(error.message ?: 'Upload failed')
            } finally {
                if (temporary != null) {
                    Files.deleteIfExists(temporary)
                }
            }
            reply.flush()
        }
    }

    static void server(int port, Path directory) {
        Files.createDirectories(directory)
        new ServerSocket(port).withCloseable { listener ->
            println "Listening on port ${listener.localPort}"
            while (true) {
                Socket socket = listener.accept()
                Thread.start {
                    try {
                        receive(socket, directory)
                    } catch (IOException error) {
                        System.err.println(error.message)
                    }
                }
            }
        }
    }

    static void client(String host, int port, Path source) {
        String name = source.fileName.toString()
        if (!validName(name)) {
            throw new IOException('Invalid file name')
        }
        long length = Files.size(source)
        new Socket().withCloseable { socket ->
            socket.connect(new InetSocketAddress(host, port), 15000)
            socket.soTimeout = 15000
            def output = new DataOutputStream(new BufferedOutputStream(socket.outputStream))
            output.writeUTF(name)
            output.writeLong(length)
            long local = Files.newInputStream(source).withCloseable { input ->
                copyAndSum(input, output, length)
            }
            output.flush()
            def reply = new DataInputStream(new BufferedInputStream(socket.inputStream))
            if (!reply.readBoolean()) {
                throw new IOException(reply.readUTF())
            }
            long remote = reply.readLong()
            println "Local checksum: ${local}, server checksum: ${remote}"
            if (local != remote) {
                throw new IOException('Checksum mismatch')
            }
            println 'Checksums match'
        }
    }
}

try {
    if (args.size() == 3 && args[0] == 'server') {
        ChecksumTransfer.server(Integer.parseInt(args[1]), Path.of(args[2]))
    } else if (args.size() == 4 && args[0] == 'client') {
        ChecksumTransfer.client(args[1], Integer.parseInt(args[2]), Path.of(args[3]))
    } else {
        throw new IllegalArgumentException('Usage: groovy main.groovy server PORT DIRECTORY | client HOST PORT FILE')
    }
} catch (IOException | IllegalArgumentException error) {
    System.err.println("Error: ${error.message}")
    System.exit(1)
}
