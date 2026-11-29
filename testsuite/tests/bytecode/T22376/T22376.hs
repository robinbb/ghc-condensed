{-# LANGUAGE TemplateHaskell #-}
import System.IO (IO, putStrLn)
import Language.Haskell.TH.Syntax (lift)
import A

main :: IO ()
main = putStrLn $(lift foo)
