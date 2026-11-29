module T2182 where
import Data.Bool (Bool)
import Data.Eq (Eq((==)))
import Text.Read (Read(readsPrec), read)
import Text.Show (Show(show))
import System.IO (IO)
import Prelude (undefined)
instance Read (IO a) where
 readsPrec = undefined
x = read "" :: IO Bool
y = show (\x -> x)
z = (\x -> x) == (\y -> y)
