{-# LANGUAGE MagicHash #-}
module Main where
import Prelude
import GHC.Exts

go :: () -> Int#
go () = 0#

main = print (lazy (I# (go $ ())))


