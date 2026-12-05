{-# LANGUAGE MagicHash #-}

module StrictBinds where

import GHC.Exts

foo = let _x = 3# +# _y
          _y = _x in
      True
