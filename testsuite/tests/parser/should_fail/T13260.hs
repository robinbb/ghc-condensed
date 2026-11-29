{-# LANGUAGE MagicHash #-}

module T13260 where

  import Prelude  -- prelude-imports: no dump; list the names by hand

  g y = case y of
    "a"# -> True
    _    -> False
