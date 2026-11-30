module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Network.Wai.Handler.Warp
import Servant

import Todo

main :: IO ()
main = do
  putStrLn "Running on port 8000"
  run 8000 $ serve (Proxy :: Proxy API) server
