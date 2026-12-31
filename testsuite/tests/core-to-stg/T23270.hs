module T23270 where

import Prelude

f :: Maybe a -> Int
f x = case x of Nothing -> 0
                _ -> error "f: unexpected value"
