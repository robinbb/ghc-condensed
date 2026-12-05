module T23740j where

x :: ()
x = a
  where
    a = ()
    _f :: a -> a
    _f = _f
