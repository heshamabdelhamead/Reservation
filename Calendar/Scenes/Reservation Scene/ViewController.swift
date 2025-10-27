//
//  ViewController.swift
//  Calendar
//
//  Created by hesham abd elhamead on 14/11/2023.
//

import UIKit

class ViewController: UIViewController,UICollectionViewDelegate,UICollectionViewDataSource,UICollectionViewDelegateFlowLayout {
    var selectedDate = Date()
    var date = Date()
    var selectedDateForHeader = Date()
    var totalSquares : [String] = []
    var montheDates : [String] = []
    var calendar = Calendar.current
    var AllYear : [[String]] = []
    var YearDates : [[String]] = []
    var monthsAndYears : [String] = []
    var selecArr : [String] = []
    var selectedDates :[String] = []
    var deselectedDates :[String] = []
    var isPriceLabelShownDict: [IndexPath: Bool] = [:]
    var weekEnds = false
    var weekDays = false
    var  oneDay = true
    var range = false
    var reservationType : String = ""
    var monthPrice : [String] = []
    var YearPrice : [[String]] = []
    var selectedIndices: [IndexPath] = []
    var curentSelectedDates : [ IndexPath] = []


    @IBOutlet weak var message: UILabel!
    @IBOutlet weak var resversionType : UISegmentedControl!
    @IBOutlet weak var calendarCollectionView: UICollectionView!

    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        setupView()
    }
    
    private func setupView(){
        setupInitialCollectionView()
        setupCollectionView()
        setAllYear()
    }
    private func setupInitialCollectionView(){
        monthsAndYears = monthAndYear(Date: selectedDateForHeader)
        calendarCollectionView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
       // calendarCollectionView.allowsMultipleSelection = true
        resversionType.addTarget(self, action: #selector(segmentedControlValueChanged(_:)), for: .valueChanged)
        message.text = "you select oneDay system"
        calendarCollectionView.allowsMultipleSelection = false
    }
    private func setupCollectionView(){
        let nib = UINib(nibName: CalendarCollectionViewCell.identifier, bundle: nil)
        calendarCollectionView.register(nib, forCellWithReuseIdentifier: CalendarCollectionViewCell.identifier)
    }
}
extension ViewController {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        
        return totalSquares.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: CalendarCollectionViewCell.identifier, for: indexPath) as! CalendarCollectionViewCell
        
        cell.date.text = AllYear[indexPath.section][indexPath.item]
        cell.price.text = YearPrice[indexPath.section][indexPath.item]
        
        //MARK: - custimize cell appearence
        // Assuming you have a isSelected property in your custom cell class
         cell.isSelected = collectionView.indexPathsForSelectedItems?.contains(indexPath) ?? false
        cell.isUserInteractionEnabled = true
        
        cell.layer.borderWidth = 1   // Set the border width
        cell.layer.borderColor = UIColor.black.withAlphaComponent(0.1).cgColor
        //   cell.layer.cornerRadius = min(bounds.width, bounds.height) / 2.0
        cell.clipsToBounds = true  //
        
        // Reset the background color for both selected and unselected states
        
        if cell.date.text == "" {
            cell.layer.borderWidth = 0
        }
       cell.backgroundColor = cell.isSelected  ? UIColor.blue : UIColor.white // or any other color for unselected state

         configureCurentSelectedCell(cell, at: indexPath)
        if  !cell.isSelected{
            cell.backgroundColor = .white
        }


        if range{
            if cell.date.text != ""{
                self.configureCell(cell, at: indexPath)
            }

        }
    
        return cell
    }
    
    
    
    
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 12
    }
    
    
    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        let view = collectionView.dequeueReusableSupplementaryView(ofKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: "header", for: indexPath) as! HeaderCollectionReusableView
        
        view.monthLabel.text = monthsAndYears[indexPath.section]
        //  collectionVIewDate.reloadData()
        return view
    }
    
    //MARK: - create an array of month and year for HeaderView
    func monthAndYear (Date : Date)-> [String]{
        var date = Date
        var arr : [String] = []
        for _ in 0...11{
            arr.append(CalendarHelper().monthString(date: date ) + CalendarHelper().yearString(date: date))
            
            date = CalendarHelper().plusMonth(date: date)
            
            
        }
        return arr
    }
    
    
    
    
    
    
    
    //MARK: - helper functions
    
    // convert date to string
    func dateToString(_ date: Date, format: String = "yyyy-MM-dd") -> String {
        let dateFormatter = DateFormatter()
        
        dateFormatter.dateFormat = format
        return dateFormatter.string(from: date)
    }
    //convert string  to date
    func stringToDate(_ dateString: String, format: String = "yyyy-MM-dd") -> Date? {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = format
        
        if let date = dateFormatter.date(from: dateString) {
            let timezone = TimeZone.current
            let seconds = TimeInterval(timezone.secondsFromGMT(for: date))
            return Date(timeInterval: seconds, since: date)
        }
        
        return nil
    }
    
    
    
    //make days for every month
    func setMOnthView(date : Date){
        montheDates.removeAll()
        totalSquares.removeAll()
        monthPrice.removeAll()
        let daysInMonth = CalendarHelper().daysInMonth(date: date)
        
        let firstDayOfMonth = CalendarHelper().firstOfMonth(date: date)
        var nextDay = firstDayOfMonth
        let startingSpace = CalendarHelper().weekDay(date: firstDayOfMonth)
        var count: Int = 1
        while(count<=42){
            if(count<=startingSpace || count - startingSpace > daysInMonth){
                totalSquares.append("")
                montheDates.append("")
                monthPrice.append("")
            }
            else{
                monthPrice.append("7.88")

                totalSquares.append(String(count - startingSpace))
                montheDates.append(dateToString(nextDay))
                nextDay = CalendarHelper().nextDay(day: nextDay)!

                
                
            }
            count += 1
        }
        // make the a complete year from selected date
        AllYear.append(totalSquares)
        YearDates.append(montheDates)
        YearPrice.append(monthPrice)
    }
    
    
    //make the entire calendar
    func setAllYear(){
        for _ in 0...11{
            setMOnthView(date: selectedDate)
            selectedDate = CalendarHelper().plusMonth(date: selectedDate)
        }
    }
    
    //MARK: - collectionview layout
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let columns : CGFloat = 7
        let collectionViewWidth = collectionView.bounds.width
        let flowlayout = collectionViewLayout as! UICollectionViewFlowLayout
        let spaceBetweenCells = (flowlayout.minimumInteritemSpacing ) * (columns-1)
        let adjstWidth : CGFloat = collectionViewWidth - spaceBetweenCells
      //  let width  = floor(adjstWidth / 7)
        let collectionViewHeight = collectionView.bounds.height
        let spacebetweenColumns = (flowlayout.minimumLineSpacing) * (columns-2)
        //  let adjstHeight : CGFloat = collectionViewHeight - spacebetweenColumns
        //let Height = floor(adjstWidth/12)
        
        let availableWidth = collectionView.frame.width - 30
        let width: CGFloat = availableWidth / 7
        
        return CGSize(width:width, height:width)
        
    }
    func collectionView(_ collectionView: UICollectionView, didEndDisplaying cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        if let cell = cell as? CalendarCollectionViewCell {
            // Hide the price label when the cell is no longer visible
            cell.price.isHidden = false
        }
    }

    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        if let cell = cell as? CalendarCollectionViewCell {
            // Make the price label visible when the cell is about to be displayed
            if isPriceLabelShownDict[indexPath] != true {
                // Hide the price label initially
                cell.price.isHidden = true

                // Show the price label with a delay of, for example, 0.5 seconds
                DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                    cell.price.isHidden = false
                    // Set the flag to indicate that the label has been shown
                    self.isPriceLabelShownDict[indexPath] = true
                }
            }
        }
    }

    override func viewWillTransition(to size: CGSize, with coordinator: UIViewControllerTransitionCoordinator) {
        super.viewWillTransition(to: size, with: coordinator)
        
        if UIDevice.current.orientation.isLandscape {
            // Landscape mode, adjust the height of the cells
            if let layout = calendarCollectionView.collectionViewLayout as? UICollectionViewFlowLayout {
                //  layout.itemSize = CGSize(width: calendarCollectionView.frame.width, height: 10)
            }
        } else {
            // Portrait mode, set the cell height back to its original value
            if let layout = calendarCollectionView.collectionViewLayout as? UICollectionViewFlowLayout {
                //     layout.itemSize = CGSize(width: calendarCollectionView.frame.width, height: 10)
            }
        }
        
        coordinator.animate(alongsideTransition: { context in
            // Perform any animations or layout updates here
            self.calendarCollectionView.collectionViewLayout.invalidateLayout()
        }, completion: { context in
            // Handle any completion tasks
        })
    }
    
    
    //MARK: - segment controll
    
    
    

    @objc func segmentedControlValueChanged(_ sender: UISegmentedControl) {
        let selectedIndex = sender.selectedSegmentIndex
        selectedIndices = []
        selectedDates = []
        deselectCellsBasedOnValues()
        // Deselect all previously selected dates
//        for selectedDate in calendarCollectionView.selectedDates {
//            calendarCollectionView.deselect(selectedDate)
//        }
        calendarCollectionView.reloadData()
        
        switch selectedIndex {
        case 0: // One Day
            // Allow selecting only one date
            oneDay = true
            weekEnds = false
            weekDays = false
            range = false
            reservationType = "you select oneDay system"
            message.text = reservationType
            calendarCollectionView.allowsMultipleSelection = false
        case 1: // Weekday (Sunday to Wednesday)
            weekEnds = false
            weekDays = true
            oneDay = false
            range = false
            reservationType = "you select WeekDay system"
            message.text = reservationType
            
            calendarCollectionView.allowsMultipleSelection = true
        case 2: // Weekend (Thursday to Saturday)
            // Allow selecting multiple dates for the weekend
            weekDays = false
            weekEnds = true
            oneDay = false
            range = false

            reservationType = "you select Weekend system"
            message.text = reservationType
            calendarCollectionView.allowsMultipleSelection = true
        case 3:
            weekDays = false
            oneDay = false
            weekEnds = false
            range = true
            calendarCollectionView.allowsMultipleSelection = true

            reservationType = "you select Range system"

        default:
            break
        }
    }
    
    
    
}

