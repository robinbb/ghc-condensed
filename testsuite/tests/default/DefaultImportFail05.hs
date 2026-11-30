-- | Import two @default@s for two different classes resolving to different types

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)
import Data.Monoid (Monoid(mempty))
import System.IO (print)
import ExportMonoidProduct
import ExportShowSum

main = print mempty
