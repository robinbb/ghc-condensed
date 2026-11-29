-- !!! Malformed infix expression
module M where
import Prelude  -- prelude-imports: no dump; list the names by hand
f a b c = a==b==c
