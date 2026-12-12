{-# LANGUAGE Strict #-}
{-# OPTIONS_GHC -fno-warn-unused-binds #-}
module Main where

import Prelude (fromInteger)

import Data.List ((++))
import Control.Monad (mapM_)
import Data.Int (Int)
import Data.String (String)
import System.IO (IO, putStrLn)

import Debug.Trace

f0 _ = "fun"
f0' ~_ = "fun2"

f1 ~n =
  case n of
    _ -> "case"
f1' ~n =
  case n of
    ~_ -> "case2"

f2 = \_ -> "lambda"
f2' = \ ~_ -> "lambda2"

newtype Age = MkAge Int

f4, f4' :: Age -> String
f4 (MkAge _) = "newtype"
f4' ~(MkAge _) = "newtype2"

main :: IO ()
main = mapM_ (\(what,f) -> putStrLn (f (v what))) fs
  where fs =
          [("fun",f0 )
          ,("fun lazy",f0')
          ,("case",f1)
          ,("case lazy",f1')
          ,("lambda",f2)
          ,("lambda lazy",f2')
          ,("newtype",(\ ~i -> f4 (MkAge i)))
          ,("newtype lazy",(\ ~i -> f4' (MkAge i)))]
        v n = trace ("evaluated in " ++ n) 1
