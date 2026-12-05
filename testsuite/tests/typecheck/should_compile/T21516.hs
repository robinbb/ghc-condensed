module T where

import Prelude (error)

import GHC.Exts

a = let _x :: forall (a :: TYPE IntRep). a
        _x = error ""
    in ()
