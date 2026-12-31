
{-# LANGUAGE DoAndIfThenElse #-}

module DoAndIfThenElse where

import Prelude

foo :: IO ()
foo = do if True
         then return ()
         else return ()
