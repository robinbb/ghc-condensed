
module T4007 where

import Prelude

f :: IO ()
f = sequence_ (replicate 10 (putStrLn "yes"))
