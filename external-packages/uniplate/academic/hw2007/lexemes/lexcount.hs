

import Prelude  -- prelude-imports: no dump; list the names by hand
import qualified Data.List.NonEmpty as NE
count file = readFile file >>= print . length . lexList

lexList x = case lex x of
    [("",_)] -> []
    [(x,y)] -> x : lexList y

count2 file = readFile file >>= putStrLn . unlines . map f . group . lines
    where
        group ("":xs) = group xs
        group (x:"":xs) = x : group xs
        group (x:y :xs) = group ((x ++ "\n" ++ y) : xs)
        group x = x

        f x | null lst = "(blank)"
            | otherwise = (maybe (error "head: empty list") NE.head . NE.nonEmpty) lst ++ " = " ++ show (length lst)
            where lst = lexList x
