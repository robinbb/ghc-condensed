
-- Test that multiline strings disallow tabs in the middle
-- of the string, like normal strings
import Prelude  -- prelude-imports: no dump; list the names by hand
x :: String
x =
  """
  ab	sadf
  """
