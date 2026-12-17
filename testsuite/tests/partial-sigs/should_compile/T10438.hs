{-# LANGUAGE PartialTypeSignatures #-}
module T10438 where

foo _f = g
  where g r = x
          where x :: _
                x = r
