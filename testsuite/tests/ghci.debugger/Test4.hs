import Prelude  -- prelude-imports: no dump; list the names by hand
data T a b = T (a -> b)

f g y = () where x = T g
