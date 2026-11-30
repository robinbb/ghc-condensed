
import Control.Monad ((>>=))
import Prelude (fromInteger)
import Data.Eq (Eq((==)))
import System.IO (IO, print)
import Data.Int

main :: IO ()
main = do x <- f
          print (x == 0x123456789ABCDEF0)

foreign import ccall "ffi018.h f"
    f :: IO Int64

