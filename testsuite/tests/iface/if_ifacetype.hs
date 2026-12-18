import Control.Monad ((>>=), (>>))
import Prelude (fromInteger)
import Data.List (concat, replicate)
import Text.Show (Show(show))
import System.IO (IO, writeFile)
import Lib
import IfaceSharingIfaceType
import GHC.Iface.Binary

main :: IO ()
main = do
  sz <- testSize MaximumCompression (concat (replicate 500 types))
  writeFile "FULLSIZE" (show sz)
  sz2 <- testSize SafeExtraCompression (concat (replicate 500 types))
  writeFile "MEDIUMSIZE" (show sz2)
  sz3 <- testSize NormalCompression (concat (replicate 500 types))
  writeFile "NORMALSIZE" (show sz3)

