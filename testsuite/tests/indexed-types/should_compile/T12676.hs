{-# LANGUAGE TypeFamilies #-}

module T12676 where

data family T a
data instance T () = MkT

foo :: (T ()) -> ()
foo MkT = ()
