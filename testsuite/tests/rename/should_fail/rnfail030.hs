-- !!! check that unqualified imports don't bring qualified names into scope
module ShouldFail ( Data.List.map ) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import Data.List ()
