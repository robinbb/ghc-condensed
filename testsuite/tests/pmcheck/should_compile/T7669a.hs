{-# LANGUAGE EmptyCase #-}

module T7669 where

data Void

foo :: Void -> ()
foo x = case x of {}
