-- Tests: sixm-server --test-resource cookbook/resources/cookbook.hello
test("the page gets an answer and an event", function(s)
  s:player({session = "s1", name = "Ada", character_id = "c1"})
  local r = s:ui("cookbook.hello.greet", {name = "World"}, "s1")
  test.ok(r.ok, r.message)
  test.eq(r.result.text, "Hello World, from the server! (Ada asked)")
  test.eq(s:messages({name = "cookbook.hello.count", to = "s1"})[1].data, {greeted = 1})
end)

test("bad params become an error code for the page", function(s)
  s:player({session = "s1", name = "Ada"})
  test.eq(s:ui("cookbook.hello.greet", {name = 42}, "s1").code, "invalid_params")
end)

test("only a page can call the method", function(s)
  test.eq(select(1, s:try_command("cookbook-hello-greet", {})), false)
end)
