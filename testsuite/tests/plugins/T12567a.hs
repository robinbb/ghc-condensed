{-# OPTIONS -fplugin Simple.Plugin  #-}

module T12567a where

-- an unused import is an error: T12567b imports this
t12567a :: ()
t12567a = ()
