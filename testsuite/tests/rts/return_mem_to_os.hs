
import Control.Monad ((>>))
import Prelude (fromInteger, maybe, error)
import Data.List ((++))
import Control.Monad (mapM_)
import Data.Int (Int)
import Text.Show (Show(show))
import Prelude (Num((+)))
import System.IO
import System.Mem
import qualified Data.List.NonEmpty as NE

main :: IO ()
main = do hSetBuffering stdout LineBuffering
          mapM_ doIter [1..3]

doIter :: Int -> IO ()
doIter n = do putStrLn ("Iteration " ++ show n)
              let xs = [n .. 1000000 + n]
              putStrLn ("Last: " ++ show (maybe (error "last: empty list") NE.last (NE.nonEmpty xs)))
              putStrLn "GC 1 start"
              performGC
              putStrLn "GC 1 done"
              putStrLn ("Head: " ++ show (maybe (error "head: empty list") NE.head (NE.nonEmpty xs)))
              putStrLn "GC 2 start"
              performGC
              putStrLn "GC 2 done"

