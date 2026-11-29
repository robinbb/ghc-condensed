-- !!! check that hiding on an unqualified import also hides the qualified name
module ShouldFail ( Data.List.map ) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import Data.List hiding ( map )
