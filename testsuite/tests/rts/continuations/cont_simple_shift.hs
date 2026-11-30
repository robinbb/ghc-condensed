-- This test is a very simple exercise of continuation capture and restore.

import Control.Monad ((>>=))
import Prelude (fromInteger)
import Data.List ((++))
import Data.Function (($))
import Control.Monad ((=<<))
import Control.Applicative (Applicative(pure))
import System.IO (IO, print)
import Prelude (Integer)
import ContIO

example :: IO [Integer]
example = do
  tag <- newPromptTag
  reset tag $ do
    n <- shift tag $ \k -> do
      a <- k (pure 2)
      b <- k (pure 3)
      pure (a ++ b)
    pure [n]

main :: IO ()
main = print =<< example
