-- !!! check that qualified imports can be restricted to certain names
module ShouldFail ( Data.List.map ) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import qualified Data.List ( foldr )
