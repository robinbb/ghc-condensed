-- | Import two conflicting @default Monoid@ declarations

import Data.Monoid (Monoid(mempty))
import System.IO (print)
import ExportMonoidProduct ()
import ExportMonoidSum ()

main = print mempty
