-- !!! Exporting non-existent type transparently
module M(T(..)) where
import Prelude  -- prelude-imports: no dump; list the names by hand
x = 'a' -- dummy definition to get round a separate bug
