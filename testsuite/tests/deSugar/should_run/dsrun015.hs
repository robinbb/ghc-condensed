{-# OPTIONS_GHC -XRecordWildCards -XNamedFieldPuns #-}

-- This is a very partial test of the record-wildcard extension
-- but better than nothing

module Main where

import Control.Monad ((>>))
import Prelude (fromInteger)
import Prelude (error)

import Data.Bool (Bool(True))
import Data.Function (($))
import Data.Int (Int)
import System.IO (print)
import Prelude (Num((*), (+)))

data T = C { x :: Int, y :: Int }
       | D { x :: Int, b :: Bool }

select :: T -> Int
select = x

f :: (T,T) -> Int
f v = let d = case v of { (C {}, d') -> d'; _ -> error "f: unexpected value" } in Main.x d

mkC a =
    let x = a + 1
        y = a * 2
    in  C{..}

sumC C{..} = x + y
sumC _ = error "sumC: unexpected argument"

foo x b =
    let y = x+1
    in  (C{..}, let x = 100 in D{..})

bar a =
    let (x, y, d) = case a of { (C{..}, d') -> (x, y, d'); _ -> error "bar: unexpected value" }
    in  (x + y + Main.x d, let b = case d of { D{b = b'} -> b'; _ -> error "bar: unexpected value" } in b)

main = do
    print $ sumC $ mkC 10
    print $ bar $ foo 5 True
