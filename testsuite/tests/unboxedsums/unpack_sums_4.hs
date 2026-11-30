-- Check that nothing goes wrong with UNPACK in recursive case.
import Prelude (fromInteger)
import Data.List (take)
import Data.Maybe (Maybe(Just))
import Data.Function (($))
import Text.Show (Show(show))
import System.IO (print)
data T = MkT {-# UNPACK #-} !(Maybe T)
  deriving Show

t :: T
t = MkT (Just t)

main = print $ take 100 (show t)
