
-- Test that multiline strings disallow smart quotes and show
-- a helpful error message, like normal strings
import Prelude  -- prelude-imports: no dump; list the names by hand
x :: String
x =
  """
  a
  ”””
