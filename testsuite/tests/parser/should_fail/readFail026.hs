module ShouldFail where
import Prelude  -- prelude-imports: no dump; list the names by hand
data T = T{a::Int}
x = T{,a=42}
