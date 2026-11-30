-- | Import a module with an unexported @default Monoid@ declaration

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)
import Data.Monoid (Monoid(mempty))
import System.IO (print)
import NonExportMonoidSum ()

main = print mempty
