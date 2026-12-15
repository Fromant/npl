object Tests {
  def main(args: Array[String]): Unit = {
    import Markdown.convert
    assert(convert("## Заголовок") == "Заголовок")
    assert(convert("- **раз** и _два_") == "раз и два")
    assert(convert("12. [*сайт*](url)") == "сайт")
    assert(convert("+ `a*b*c` и ~~текст~~") == "a*b*c и текст")
    assert(convert("foo_bar_baz") == "foo_bar_baz")
    assert(convert("") == "")
    println("OK")
  }
}
