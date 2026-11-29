-- !!! Exporting a class method should not export the class too
module B where
import Prelude  -- prelude-imports: no dump; list the names by hand
import A
f :: Class a => a -> a
f = method
