{-# LANGUAGE TypeAbstractions #-}
{-# LANGUAGE TypeApplications #-}
{-# LANGUAGE GADTs #-}
{-# LANGUAGE ExistentialQuantification #-}

module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Some = forall a. Some a

Some @_a x = Some (5 :: Integer)

main = do
  print (x :: a)
