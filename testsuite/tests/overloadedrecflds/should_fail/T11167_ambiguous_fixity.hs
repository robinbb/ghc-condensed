module T11167_ambiguous_fixity where
import Prelude  -- prelude-imports: no dump; list the names by hand
import T11167_ambiguous_fixity_A
import T11167_ambiguous_fixity_B

x a = (a :: A) `foo` 0
