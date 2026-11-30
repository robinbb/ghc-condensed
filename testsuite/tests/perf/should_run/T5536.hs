
import Control.Monad ((>>))
import Prelude (fromInteger)
import Data.List (replicate)
import Control.Monad (Monad((>>=)))
import System.IO (IO, putStr, readFile, writeFile)
main :: IO ()
main = do writeFile "T5536.data" (replicate 10000000 'a')
          readFile "T5536.data" >>= putStr

