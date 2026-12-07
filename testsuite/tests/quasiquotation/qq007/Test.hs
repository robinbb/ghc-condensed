{-# LANGUAGE QuasiQuotes #-}
module Test where

import Prelude (fromInteger)
import Prelude (error)

import Prelude (Num((*)))

import QQ

f :: [pq| foo |]    -- Expands to Int -> Int
[pq| blah |]        -- Expands to f x = x

h [pq| foo |] = f [pq| blah |] * 8
h _ = error "h: unexpected argument"
        -- Expands to h (Just x) = f (x+1) * 8



