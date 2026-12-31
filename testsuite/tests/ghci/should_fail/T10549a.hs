{-# OPTIONS_GHC -O #-}
module Main(main, go) where
import Prelude
import GHC.Exts
main = print 1
go (Ptr a) = a
