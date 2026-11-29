{-# LANGUAGE MagicHash #-}
module Main where
import Prelude  -- prelude-imports: no dump; list the names by hand
import GHC.Exts

go :: () -> Int#
go () = 0#

main = print (I# (go $ ()))


