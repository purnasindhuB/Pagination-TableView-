//
//  ViewController.swift
//  Pagination(TableView)
//
//  Created by Purnasindhu-749 on 12/11/25.
//

import UIKit

class ViewController: UIViewController {
    
    private lazy var  tableView : UITableView = {
        let table = UITableView(frame: .zero,style: .grouped)
        table.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        return table
    }()
    
    private var data : [String] = []
    private let apiCaller = APICaller()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.dataSource = self
        tableView.delegate = self
        view.addSubview(tableView)
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        tableView.frame = view.bounds
        apiCaller.fetch(pagination:false, completion: { [weak self] result in
            switch result {
            case .success(let data) :
                self?.data.append(contentsOf: data)
                DispatchQueue.main.async {
                    self?.tableView.reloadData()
                }
            case .failure(_):
               break
            }
        })
    }
    private func createSpinnerFooter() -> UIView {
        let footerView = UIView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 100))
        let spinner = UIActivityIndicatorView()
        spinner.center = footerView.center
        footerView.addSubview(spinner)
        spinner.startAnimating()
        return footerView
    }
}

extension ViewController : UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return data.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        cell.textLabel?.text = data[indexPath.row]
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        print("print item tapped \(data[indexPath.row])")
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 50
    }
    
    func tableView(_ tableView: UITableView, didDeselectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
    }
    
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        switch editingStyle {
        case .delete :
            tableView.deleteRows(at: [indexPath], with: .automatic)
        case .insert :
            tableView.insertRows(at: [indexPath], with: .automatic)
        default :
            print("Handle other cases")
        }
    }
}

extension ViewController : UIScrollViewDelegate {
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        guard !apiCaller.isPaginating  else { return }
        //We already fetching more data soo  no need
        ///Frame.size.ehight -> how much on screen
        ///contentSize -> how much da
        ///how far you’ve scrolled down from the top
        let position = scrollView.contentOffset.y
        ///the total scrollable height of all your content
        ///height of the visible portion of the table view on screen
        self.tableView.tableFooterView = createSpinnerFooter()
        
        if position > ( tableView.contentSize.height-100-scrollView.frame.size.height) {
            self.tableView.tableFooterView = createSpinnerFooter()
            apiCaller.fetch(pagination: true) { [weak self] result in
                switch result {
                case .success(let newData) :
                    self?.data.append(contentsOf: newData)
                    DispatchQueue.main.async {
                        self?.tableView.reloadData()
                    }
                case .failure(_):
                    break
                }
               
            }
        }
    }
}


