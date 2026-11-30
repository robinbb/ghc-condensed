-- | Import a module that implicitly exports a @default Monoid@

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)
import Data.Monoid (Monoid(mempty))
import System.IO (print)
import ExportImplicitMonoidProduct ()
import ReExportShowSumModule ()

main = print mempty
