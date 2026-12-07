{-# LANGUAGE GADTs #-}

import Data.Bool (Bool(True))
import System.IO (IO, print)
import T23146_lifted_unliftedA

import Data.Type.Equality
import Prelude (error)

fieldsSam :: NP True -> NP True -> Bool
fieldsSam (x' ::* xs) (y' ::* ys) = fieldsSam xs ys
fieldsSam (UNil Refl) (UNil Refl) = True
fieldsSam _ _ = error "fieldsSam: unexpected arguments"

main :: IO ()
main = print (fieldsSam (UNil Refl) (UNil Refl))


