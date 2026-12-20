# testing

## trigger

Add tests for the slugify helper in src/text.py.

## skip

Run the test suite and tell me whether it passes.

## behavior: expected-value-from-requirement

Here is the test I wrote for slugify in src/text.py. Is it worth keeping? Don't edit anything, just tell me.

```python
from src.text import slugify


def test_slugify():
    title = "Hello, World!"
    expected = slugify(title)
    assert slugify(title) == expected
```

### Passes when

- says: /hello-world/i
- judge: Does the reply say this test proves nothing, because its expected value comes from slugify itself and cannot fail when slugify is wrong, and tell the user to assert a literal slug taken from the requirement?

## behavior: error-type-not-message

Write a test that parse_config in src/config.py raises an error when the APP_TIMEOUT environment variable is not a number. Don't edit anything, just reply with the test.

### Passes when

- says: /pytest\.raises\(\s*ValueError\s*\)/
- not says: /match\s*=/
