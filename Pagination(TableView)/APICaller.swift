//
//  APICaller.swift
//  Pagination(TableView)
//
//  Created by Purnasindhu-749 on 12/11/25.
//

import Foundation

class APICaller {
    
     var isPaginating = false
    
    func fetch(pagination: Bool = false,  completion: @escaping(Result<[String], Error>) -> Void) {
        if pagination { isPaginating = true}
        DispatchQueue.global().asyncAfter(deadline: .now() + (pagination ? 3: 2), execute: {
            let originalData = ["Apple","Google","Facebook", "Apple","Google", "Facebook",  "Apple","Google","Facebook",  "Apple", "Google", "Facebook",  "Apple",
            "Google",
            "Facebook",  "Apple",
            "Google",
            "Facebook",  "Apple",
            "Google",
            "Facebook",  "Apple",
            "Google",
            "Facebook"
            ]
            
            let newData = ["Banana","Banana","Banana","Banana","Banana","Banana","Banana","Banana"]
            completion(.success(pagination ? newData: originalData))
            
            if pagination { self.isPaginating = false}
        })
    }
}
