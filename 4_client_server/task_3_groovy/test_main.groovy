def loader = new GroovyClassLoader()
loader.parseClass(new File('main.groovy'))
def transfer = loader.loadClass('ChecksumTransfer')

byte[] data = new byte[8195]
data[0] = (byte) 255
data[8191] = (byte) 128
data[8194] = 1
def output = new ByteArrayOutputStream()
assert transfer.copyAndSum(new ByteArrayInputStream(data), output, data.length) == 384
assert Arrays.equals(output.toByteArray(), data)
assert transfer.copyAndSum(new ByteArrayInputStream(new byte[0]), output, 0) == 0

boolean incomplete = false
try {
    transfer.copyAndSum(new ByteArrayInputStream(data), output, data.length + 1)
} catch (EOFException expected) {
    incomplete = true
}
assert incomplete
assert transfer.validName('данные.bin')
assert !transfer.validName('../data.bin')
assert !transfer.validName('dir\\data.bin')
assert !transfer.validName('NUL.txt')

println 'All tests passed'
