-- !!! check that hiding works with qualified imports
module ShouldFail ( Data.List.map ) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import qualified Data.List hiding ( map )
