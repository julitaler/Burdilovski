package model;

public class Patient {
    private int id;
    private String name;
    private String status;
    private String finalDiagnosis;

    public Patient(int id, String name, String status, String finalDiagnosis) {
        this.id = id;
        this.name = name;
        this.status = status;
        this.finalDiagnosis = finalDiagnosis;
    }
    public int getId() { return id; }
    public String getName() { return name; }
    public String getStatus() { return status; }
    public String getFinalDiagnosis() { return finalDiagnosis; }
}