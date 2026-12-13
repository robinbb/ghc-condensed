{-# LANGUAGE TypeFamilies #-}

-- Only the type operator (#) is exported
module T25901_sub_c_helper (C(type ..)) where

class C a b where
  type a # b
  (#) :: a -> b -> ()

-- the unexported operator is used by this instance (an unused name is an error here).
instance C () () where
  type () # () = ()
  (#) = (#)
