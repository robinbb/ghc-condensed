{-# LANGUAGE MagicHash #-}
module Main (main) where

import Prelude
import GHC.Exts (Int#, RuntimeRep, TYPE)
import Type.Reflection
import Type.Reflection.Unsafe (mkTyCon, tyConFingerprint, tyConKindArgs, tyConKindRep)

-- A TyCon rebuilt from its package, module and name has the fingerprint
-- the compiler gave it, which Data.Binary's instance for TypeRep relies on
-- when it decodes one. The compiler computed the primitive TyCons'
-- fingerprints from GHC.Prim while their representations named GHC.Types
-- (T22510), so a rebuilt TYPE, FUN or Int# differed from the original.
rebuilt :: String -> TyCon -> IO ()
rebuilt what tc = do
  let tc' = mkTyCon (tyConPackage tc) (tyConModule tc) (tyConName tc)
                    (tyConKindArgs tc) (tyConKindRep tc)
  putStrLn (what ++ ": " ++ tyConModule tc ++ ", same fingerprint "
            ++ show (tyConFingerprint tc' == tyConFingerprint tc))

main :: IO ()
main = do
  rebuilt "Int" (typeRepTyCon (typeRep @Int))
  rebuilt "RuntimeRep" (typeRepTyCon (typeRep @RuntimeRep))
  rebuilt "Int#" (typeRepTyCon (typeRep @Int#))
  rebuilt "TYPE" (typeRepTyCon (typeRep @TYPE))
  rebuilt "FUN" (typeRepTyCon (typeRep @(Int -> Int)))
