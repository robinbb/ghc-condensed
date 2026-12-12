module D where

import Prelude  -- prelude-imports: no dump; list the names by hand

import A
import qualified Data.List.NonEmpty as NE

data MyFunc = MyFunc String (IO Int)

funcCaf :: [MyFunc]
funcCaf = [MyFunc "square" square]

f1 :: MyFunc -> String
f1 (MyFunc s _) = s

f2 :: MyFunc -> IO Int
f2 (MyFunc _ d) = d

main :: IO ()
main = do
    mainx
    putStrLn $ show $ length funcCaf
    putStrLn $ show $ f1 $ maybe (error "head: empty list") NE.head (NE.nonEmpty funcCaf)
    yay <- f2 $ maybe (error "head: empty list") NE.head (NE.nonEmpty funcCaf)
    print yay
