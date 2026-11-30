-- | Import a @default Monoid (Sum Integer)@ declaration

import Control.Monad ((>>))
import Prelude (fromInteger)
import Data.Monoid (Monoid(mempty))
import System.IO (print)
import ExportMonoidSum ()

main = do print mempty
          print 42     -- the built-in @default Num (Integer, Double)@ stays in effect
