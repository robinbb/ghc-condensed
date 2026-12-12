{-# LANGUAGE TemplateHaskell #-}
module T23036 where

import Prelude (undefined)

a, b, c :: ()
a = $([|let _x = undefined in ()|])
b = $([|let !_x = undefined in ()|])
c = $([|let ~_x = undefined in ()|])

-- Test strictness annotations are also correctly handled in function and pattern binders
d, e, f:: ()
d = $([|let !(_x,_y) = undefined in ()|])
e = $([|let (!_x,_y,~_z) = undefined in ()|])
f = $([|let _f !_x ~_y _z = undefined in ()|])

