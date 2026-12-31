{-# LANGUAGE BangPatterns #-}

module Main where

import Prelude

-- This should fail even though _y is unused
f _ = let !(_y, ()) = case Just undefined of { Just (Just _y) -> (_y, ()); _ -> error "f: unexpected value" } in True

main = print (f False)
