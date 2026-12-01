module Main(main) where
import Prelude (fromInteger)
import Data.List (lines, map)
import Data.Function (($), (.))
import Text.Read (read)
import Numbers ()
import Vectors ()
import Hide
import MyIO
import EdgePlate ()
import Postscript ()
import Control.Monad
import System.IO
import NofibUtils

main = do
  input <- hGetContents stdin
  replicateM_ 20 $ do
    ls <- salt input
    (getFilename $
      process (\viewdir -> hiddenline viewdir. map read. lines)) (lines ls)
