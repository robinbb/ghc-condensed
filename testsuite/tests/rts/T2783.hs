import Control.Monad ((>>=))
import Prelude (fromInteger)
import Data.Function (($))
import Control.Monad (Monad(return))
import System.IO (print)
import Prelude (Num((-)))
main = print $ do x <- [ 0 .. 5 ] ; let { y = 5 - y } ; return y
