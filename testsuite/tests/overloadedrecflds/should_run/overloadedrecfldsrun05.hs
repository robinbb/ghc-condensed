-- Test that duplicate record fields work with record puns and
-- RecordWildCards

{-# LANGUAGE RecordWildCards #-}

import Prelude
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
