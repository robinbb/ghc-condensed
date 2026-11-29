{-# LANGUAGE MagicHash #-}
module Main where
import Data.Function (($))
import System.IO (print)
import GHC.Exts

go :: () -> Int#
go () = 0#

main = print (lazy (I# (go $ ())))


