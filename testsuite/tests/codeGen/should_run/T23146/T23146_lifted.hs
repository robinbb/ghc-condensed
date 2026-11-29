{-# LANGUAGE GADTs #-}

import Data.Bool (Bool(True))
import System.IO (IO, print)
import T23146_liftedA

fieldsSam :: NP xs -> NP xs -> Bool
fieldsSam (x' ::* xs) (y' ::* ys) = fieldsSam xs ys
fieldsSam UNil UNil = True

main :: IO ()
main = print (fieldsSam UNil UNil)

