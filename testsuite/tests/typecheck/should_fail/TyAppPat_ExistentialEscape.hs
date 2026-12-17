{-# LANGUAGE TypeAbstractions #-}
{-# LANGUAGE TypeApplications #-}

module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Some = forall a. Some a

foo (Some @a x) = (x :: a)

main = do
  print (foo (Some (5 :: Integer)) :: Integer)
