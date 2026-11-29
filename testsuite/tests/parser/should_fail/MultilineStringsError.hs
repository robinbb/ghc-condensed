
-- Test that the error message containing multiline strings is well-formatted.
import Prelude  -- prelude-imports: no dump; list the names by hand
x :: Int
x =
  """
  this is
  a test
  """
