-- !!! conflicting exports for a function name
module ShouldFail ( Data.List.map, module ShouldFail ) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import qualified Data.List
map = undefined
