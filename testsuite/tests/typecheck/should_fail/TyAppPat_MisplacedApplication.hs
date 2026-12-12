{-# LANGUAGE TypeAbstractions #-}
{-# LANGUAGE TypeApplications #-}
{-# LANGUAGE GADTs #-}
{-# LANGUAGE ExistentialQuantification #-}

module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

data T a = MkT a a

foo1 (MkT x @a _y) = (x :: a)
foo2 (MkT x @a _y @_b) = (x :: a)

main = do
  print @Bool (foo1 (MkT True False))
  print @Bool (foo2 (MkT True False))
