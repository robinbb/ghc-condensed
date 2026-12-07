-- !!! Tickled a bug in core2stg 
-- !!! (CoreSyn.Coerce constructors were not peeled off
-- !!! when converting CoreSyn.App)

module Main where

import Data.Eq ((==))
import Prelude (fromInteger)
import Prelude (error)

import Control.Monad (Monad(return, (>>=)))
import Data.Int (Int)
import Data.String (String)
import System.IO (IO)

getData :: String -> IO ()
getData filename = case leng filename of {0 -> return (); _ -> error "getData: unexpected value" }
leng :: String -> Int
leng [] = 0 --case ls of {[] -> 0 ; (_:xs) -> 1 + leng xs }
leng ls = leng ls

f [] [] = []
f xs ys = f xs ys

main =
     return ()  >>= \ _ ->
     case f [] [] of { [] -> getData []; _ -> error "main: unexpected value" }
