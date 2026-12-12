{-# LANGUAGE TypeAbstractions #-}
{-# LANGUAGE TypeApplications #-}
{-# LANGUAGE GADTs #-}
{-# LANGUAGE ExistentialQuantification #-}

module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

x :: Integer
Just @_a x = Just (5 :: Integer)

main = do
  print x
