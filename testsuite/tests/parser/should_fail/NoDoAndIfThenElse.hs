
{-# LANGUAGE NoDoAndIfThenElse #-}

module NoDoAndIfThenElse where

import Prelude  -- prelude-imports: no dump; list the names by hand

foo :: IO ()
foo = do if True
         then return ()
         else return ()
