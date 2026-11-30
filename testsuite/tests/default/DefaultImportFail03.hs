-- | Import a module that imports but doesn't re-export a @default Monoid@

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)
import Data.Monoid (Monoid(mempty))
import System.IO (print)
import UnExportMonoidSum ()

main = print mempty
