-- | Import two conflicting @default Monoid@ declarations

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)
import Data.Monoid (Monoid(mempty))
import System.IO (print)
import ExportMonoidProduct ()
import ExportMonoidSum ()

main = print mempty
