import Control.Monad ((>>))
import Prelude (fromInteger)
import Data.List (map, sum)
import Data.Function ((.))
import Control.Monad (Monad((>>=)), mapM)
import Data.Int (Int)
import System.IO (IO, print)
import Prelude (Integer, fromIntegral)
import Data.IORef
import GHC.IORef
import Data.Word

main :: IO ()
main = do
    r <- newIORef 42 :: IO (IORef Int)
    mapM (atomicSwapIORef r) [0..1000] >>= print
    mapM (atomicSwapIORef r) [0..1000000] >>= print . sum . map (fromIntegral :: Int -> Integer)
    readIORef r >>= print
