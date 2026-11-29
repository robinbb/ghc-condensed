module T where

import Prelude (error)

import GHC.Exts

a = let x :: forall (a :: TYPE IntRep). a
        x = error ""
    in ()
