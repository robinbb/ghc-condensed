-- Test that duplicate record fields work with NamedFieldPuns and
-- RecordWildCards

{-# LANGUAGE NamedFieldPuns, RecordWildCards #-}

import Control.Monad ((>>))
import Prelude (fromInteger)
import Data.Int (Int)
import Text.Show (Show)
import System.IO (print)
data S = MkS { foo :: Int }
  deriving Show
data T = MkT { foo :: Int }
  deriving Show

f MkS{foo} = MkT{foo}

g MkT{..} = MkS{..}

h MkS{} = let foo = 6 in MkS { foo }

main = do print a
          print b
          print c
          print d
  where
    foo = 42

    a = MkS{foo}
    b = f a
    c = g b
    d = h c
