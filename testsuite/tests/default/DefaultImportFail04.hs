-- | Import a module that re-exports a whole other module that exports a default.
--   The module re-export should *not* re-export the default.

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)
import Data.Monoid (Monoid(mempty))
import System.IO (print)
import ReExportShowSumModule

main = print mempty
