import scala.io.Source
import java.util.regex.Matcher.quoteReplacement

object Markdown {
  private val prefix = """^ {0,3}(?:#{1,6}|[-+*]|\d+[.)])(?:\s+|$)""".r
  private val link = """!?\[([^\]]*)\]\((?:[^()]|\([^()]*\))*\)""".r
  private val emphasis = """(\*\*|__|~~|\*|(?<!\w)_)(?=\S)(.+?)(?<=\S)\1""".r
  private val code = """(\x60+)(.+?)\1""".r

  private def plain(s: String): String = {
    val links = link.replaceAllIn(s, m => quoteReplacement(m.group(1)))
    emphasis.replaceAllIn(links, m => quoteReplacement(m.group(2)))
  }

  def convert(line: String): String = {
    val body = prefix.replaceFirstIn(line, "")
    val result = new StringBuilder
    var start = 0
    for (m <- code.findAllMatchIn(body)) {
      result.append(plain(body.substring(start, m.start)))
      result.append(m.group(2))
      start = m.end
    }
    result.append(plain(body.substring(start))).toString
  }

  def main(args: Array[String]): Unit = {
    val console = Option(System.console())
    val input = if (args.nonEmpty) Source.fromFile(args(0), "UTF-8")
                else Source.fromInputStream(System.in, console.map(_.charset().name()).getOrElse("UTF-8"))
    val output = console.map(_.writer()).getOrElse(
      new java.io.PrintWriter(System.out, true, java.nio.charset.StandardCharsets.UTF_8)
    )
    try input.getLines().foreach(line => output.println(convert(line)))
    finally {
      output.flush()
      input.close()
    }
  }
}
