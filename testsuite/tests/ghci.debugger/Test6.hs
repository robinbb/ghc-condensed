import Prelude  -- prelude-imports: no dump; list the names by hand
f xs = head xs

g xs = f xs

main = g []
