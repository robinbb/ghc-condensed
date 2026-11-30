{-# LANGUAGE MonoLocalBinds #-}

module T21023( f ) where
     import Prelude (fromInteger)
     x = 5
     f v = (v,x)
